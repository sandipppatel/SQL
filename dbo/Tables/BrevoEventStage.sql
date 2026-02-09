CREATE TABLE [dbo].[BrevoEventStage] (
    [BatchId]   UNIQUEIDENTIFIER   NOT NULL,
    [MessageId] NVARCHAR (150)     NOT NULL,
    [Event]     NVARCHAR (25)      NOT NULL,
    [EventDate] DATETIMEOFFSET (3) NOT NULL,
    [Email]     NVARCHAR (255)     NULL
);


GO

CREATE CLUSTERED INDEX [IX_BrevoEventStage_BatchId]
    ON [dbo].[BrevoEventStage]([BatchId] ASC);


GO

