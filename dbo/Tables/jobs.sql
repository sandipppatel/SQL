CREATE TABLE [dbo].[jobs] (
    [req_id]                        INT            IDENTITY (1, 1) NOT NULL,
    [uid]                           NVARCHAR (255) NOT NULL,
    [status]                        NVARCHAR (50)  NULL,
    [source_vms]                    NVARCHAR (100) NULL,
    [requested_workers]             INT            NULL,
    [title]                         NVARCHAR (500) NULL,
    [description]                   NVARCHAR (MAX) NULL,
    [start_date]                    DATE           NULL,
    [end_date]                      DATE           NULL,
    [enterprise_job_posting_number] NVARCHAR (100) NULL,
    [classification_name]           NVARCHAR (100) NULL,
    [enterprise_name]               NVARCHAR (255) NULL,
    [client_name]                   NVARCHAR (255) NULL,
    [client_uid]                    NVARCHAR (255) NULL,
    [currency]                      NVARCHAR (10)  NULL,
    [created]                       DATETIME       NULL,
    [modified]                      DATETIME       NULL,
    [full_json]                     NVARCHAR (MAX) NULL,
    [inserted_at]                   DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([req_id] ASC),
    UNIQUE NONCLUSTERED ([uid] ASC),
    CONSTRAINT [UQ_jobs_uid] UNIQUE NONCLUSTERED ([uid] ASC)
);


GO

CREATE NONCLUSTERED INDEX [idx_uid]
    ON [dbo].[jobs]([uid] ASC);


GO

CREATE NONCLUSTERED INDEX [idx_status]
    ON [dbo].[jobs]([status] ASC);


GO

