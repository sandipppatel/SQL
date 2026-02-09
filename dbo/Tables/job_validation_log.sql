CREATE TABLE [dbo].[job_validation_log] (
    [id]                      BIGINT        IDENTITY (1, 1) NOT NULL,
    [portal_name]             NVARCHAR (50) NULL,
    [validation_started_at]   DATETIME2 (7) NULL,
    [validation_completed_at] DATETIME2 (7) NULL,
    [total_checked]           INT           DEFAULT ((0)) NULL,
    [active_jobs]             INT           DEFAULT ((0)) NULL,
    [expired_jobs]            INT           DEFAULT ((0)) NULL,
    [invalid_urls]            INT           DEFAULT ((0)) NULL,
    [errors]                  INT           DEFAULT ((0)) NULL,
    [status]                  NVARCHAR (20) DEFAULT ('running') NULL,
    [error_message]           NTEXT         NULL,
    PRIMARY KEY CLUSTERED ([id] ASC),
    CHECK ([status]='failed' OR [status]='completed' OR [status]='running')
);


GO

CREATE NONCLUSTERED INDEX [idx_validation_log_portal]
    ON [dbo].[job_validation_log]([portal_name] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_validation_log_status]
    ON [dbo].[job_validation_log]([status] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_validation_log_started_at]
    ON [dbo].[job_validation_log]([validation_started_at] ASC);


GO

