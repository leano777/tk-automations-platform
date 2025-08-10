/**
 * Global Error Handling Utilities for N8N Workflows
 * 
 * This module provides reusable error handling functions that can be imported
 * into any n8n workflow to implement consistent error handling, logging, 
 * notifications, and retry logic.
 */

/**
 * Enhanced Try-Catch wrapper for risky operations
 * @param {Function} operation - The risky operation to execute
 * @param {Object} config - Configuration object
 * @param {Object} context - N8N context ($json, $node, etc.)
 * @returns {Object} Result with success/error status and data
 */
async function executeWithErrorHandling(operation, config = {}, context = {}) {
    const {
        maxRetries = 3,
        retryDelayMs = 5000,
        backoffMultiplier = 2.0,
        retryableErrors = ['ECONNRESET', 'ENOTFOUND', 'ETIMEDOUT', 'EAI_AGAIN'],
        retryableStatusCodes = [500, 502, 503, 504, 429],
        logToDatabase = true,
        sendSlackAlert = true,
        workflowId = context.$workflow?.id || 'unknown',
        workflowName = context.$workflow?.name || 'Unknown Workflow',
        nodeId = context.$node?.name || 'unknown',
        nodeName = context.$node?.displayName || 'Unknown Node',
        executionId = context.$executionId || 'unknown',
        requestId = context.$json?.request_id || null
    } = config;

    let attempt = 0;
    let lastError = null;

    while (attempt <= maxRetries) {
        try {
            // Execute the operation
            const result = await operation();
            
            // If we had previous failures but this succeeded, log the recovery
            if (attempt > 0) {
                await logToSystem({
                    level: 'info',
                    type: 'retry_success',
                    message: `Operation succeeded after ${attempt} retries`,
                    executionId,
                    workflowId,
                    workflowName,
                    nodeId,
                    nodeName,
                    requestId,
                    contextData: { 
                        totalAttempts: attempt + 1,
                        finalResult: result
                    }
                });
            }

            return {
                success: true,
                data: result,
                attempts: attempt + 1,
                error: null
            };

        } catch (error) {
            lastError = error;
            attempt++;

            const errorInfo = {
                name: error.name,
                message: error.message,
                code: error.code,
                status: error.status || error.statusCode,
                stack: error.stack,
                response: error.response?.data || error.response,
                attempt: attempt,
                maxRetries: maxRetries
            };

            // Log every attempt
            await logToSystem({
                level: attempt <= maxRetries ? 'warn' : 'error',
                type: getErrorType(error),
                message: `Operation failed (attempt ${attempt}/${maxRetries + 1}): ${error.message}`,
                errorCode: getErrorCode(error),
                executionId,
                workflowId,
                workflowName,
                nodeId,
                nodeName,
                requestId,
                retryCount: attempt - 1,
                maxRetries: maxRetries,
                isRetryable: isErrorRetryable(error, retryableErrors, retryableStatusCodes),
                errorDetails: errorInfo,
                contextData: context.$json || {}
            });

            // Check if we should retry
            if (attempt <= maxRetries && isErrorRetryable(error, retryableErrors, retryableStatusCodes)) {
                const delay = Math.floor(retryDelayMs * Math.pow(backoffMultiplier, attempt - 1));
                await new Promise(resolve => setTimeout(resolve, delay));
                continue;
            }

            // If we've exhausted retries or error is not retryable, break
            break;
        }
    }

    // Final failure - send notifications
    if (sendSlackAlert) {
        await sendSlackErrorAlert({
            error: lastError,
            workflowName,
            nodeName,
            executionId,
            attempts: attempt,
            executionUrl: `https://your-n8n-instance.com/workflow/${workflowId}/executions/${executionId}`
        });
    }

    return {
        success: false,
        data: null,
        attempts: attempt,
        error: lastError
    };
}

/**
 * Determine if an error is retryable
 */
function isErrorRetryable(error, retryableErrors, retryableStatusCodes) {
    // Check error codes (network errors)
    if (error.code && retryableErrors.includes(error.code)) {
        return true;
    }

    // Check HTTP status codes
    const status = error.status || error.statusCode || error.response?.status;
    if (status && retryableStatusCodes.includes(status)) {
        return true;
    }

    // Check for specific error patterns
    const message = error.message?.toLowerCase() || '';
    if (message.includes('timeout') || message.includes('network') || message.includes('connection')) {
        return true;
    }

    return false;
}

/**
 * Get standardized error type
 */
function getErrorType(error) {
    const status = error.status || error.statusCode || error.response?.status;
    
    if (status >= 500 && status < 600) return 'http_5xx';
    if (status >= 400 && status < 500) return 'http_4xx';
    if (status === 429) return 'rate_limit';
    if (error.code === 'ETIMEDOUT') return 'timeout';
    if (error.code && error.code.startsWith('E')) return 'network_error';
    if (error.name === 'ValidationError') return 'validation_error';
    
    return 'system_error';
}

/**
 * Get standardized error code
 */
function getErrorCode(error) {
    const status = error.status || error.statusCode || error.response?.status;
    if (status) return `HTTP_${status}`;
    if (error.code) return error.code;
    return 'UNKNOWN_ERROR';
}

/**
 * Log to database
 */
async function logToSystem(logData) {
    try {
        // This would be implemented as a database insert in n8n
        // For now, we'll structure the data for database insertion
        const logEntry = {
            request_id: logData.requestId,
            execution_id: logData.executionId,
            workflow_id: logData.workflowId,
            workflow_name: logData.workflowName,
            node_id: logData.nodeId,
            node_name: logData.nodeName,
            log_level: logData.level,
            log_type: logData.type,
            message: logData.message,
            error_code: logData.errorCode,
            error_details: logData.errorDetails ? JSON.stringify(logData.errorDetails) : null,
            context_data: logData.contextData ? JSON.stringify(logData.contextData) : null,
            retry_count: logData.retryCount || 0,
            max_retries: logData.maxRetries || 0,
            is_retryable: logData.isRetryable || false
        };

        // In actual n8n workflow, this would be a Postgres node execution
        console.log('Log Entry:', logEntry);
        return logEntry;

    } catch (error) {
        // If logging fails, at least console.log it
        console.error('Failed to log to database:', error);
        console.error('Original log data:', logData);
    }
}

/**
 * Send Slack error alert
 */
async function sendSlackErrorAlert({ error, workflowName, nodeName, executionId, attempts, executionUrl }) {
    try {
        const errorMessage = {
            channel: '#automation-alerts',
            blocks: [
                {
                    type: 'header',
                    text: {
                        type: 'plain_text',
                        text: '🚨 Workflow Error Alert'
                    }
                },
                {
                    type: 'section',
                    fields: [
                        {
                            type: 'mrkdwn',
                            text: `*Workflow:* ${workflowName}`
                        },
                        {
                            type: 'mrkdwn',
                            text: `*Node:* ${nodeName}`
                        },
                        {
                            type: 'mrkdwn',
                            text: `*Error:* ${error.message}`
                        },
                        {
                            type: 'mrkdwn',
                            text: `*Attempts:* ${attempts}`
                        }
                    ]
                },
                {
                    type: 'section',
                    text: {
                        type: 'mrkdwn',
                        text: `*Error Details:*\n\`\`\`${error.stack || error.message}\`\`\``
                    }
                },
                {
                    type: 'actions',
                    elements: [
                        {
                            type: 'button',
                            text: {
                                type: 'plain_text',
                                text: 'View Execution'
                            },
                            url: executionUrl,
                            style: 'danger'
                        }
                    ]
                }
            ]
        };

        // In actual n8n workflow, this would be a Slack node execution
        console.log('Slack Alert:', errorMessage);
        return errorMessage;

    } catch (alertError) {
        console.error('Failed to send Slack alert:', alertError);
    }
}

/**
 * HTTP Request wrapper with error handling
 */
async function makeHttpRequestWithRetry(options, context = {}) {
    const operation = async () => {
        // This would be the actual HTTP request in n8n
        // For example: using n8n's HTTP Request node
        const response = await fetch(options.url, {
            method: options.method || 'GET',
            headers: options.headers || {},
            body: options.body ? JSON.stringify(options.body) : undefined
        });

        if (!response.ok) {
            const error = new Error(`HTTP ${response.status}: ${response.statusText}`);
            error.status = response.status;
            error.response = await response.text();
            throw error;
        }

        return await response.json();
    };

    return await executeWithErrorHandling(operation, {
        maxRetries: 3,
        retryDelayMs: 5000,
        retryableStatusCodes: [500, 502, 503, 504, 429, 408],
        ...context
    }, context);
}

/**
 * Database operation wrapper with error handling
 */
async function executeDatabaseOperation(query, params = [], context = {}) {
    const operation = async () => {
        // This would be the actual database query in n8n
        // For example: using n8n's Postgres node
        console.log('Executing query:', query, params);
        // Return mock result for now
        return { rows: [], rowCount: 0 };
    };

    return await executeWithErrorHandling(operation, {
        maxRetries: 2,
        retryDelayMs: 1000,
        retryableErrors: ['ECONNRESET', 'ECONNREFUSED', 'connection terminated'],
        ...context
    }, context);
}

/**
 * Validation wrapper with error handling
 */
async function validateDataWithErrorHandling(data, schema, context = {}) {
    const operation = async () => {
        // This would be actual validation logic
        // For example: using Joi, Yup, or custom validation
        if (!data) {
            throw new Error('Data is required');
        }
        
        // Mock validation
        return { valid: true, data: data };
    };

    return await executeWithErrorHandling(operation, {
        maxRetries: 0, // Don't retry validation errors
        sendSlackAlert: false, // Don't alert on validation errors initially
        ...context
    }, context);
}

// Export all functions for use in n8n workflows
module.exports = {
    executeWithErrorHandling,
    makeHttpRequestWithRetry,
    executeDatabaseOperation,
    validateDataWithErrorHandling,
    logToSystem,
    sendSlackErrorAlert,
    isErrorRetryable,
    getErrorType,
    getErrorCode
};
