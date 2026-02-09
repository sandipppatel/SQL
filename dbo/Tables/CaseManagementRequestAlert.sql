CREATE TABLE [dbo].[CaseManagementRequestAlert] (
    [RequestAlertID] INT      IDENTITY (1, 1) NOT NULL,
    [RequestID]      INT      NOT NULL,
    [Time]           DATETIME NOT NULL,
    [CreatedBy]      INT      NOT NULL,
    [CreatedOn]      DATETIME NOT NULL,
    [Sent]           BIT      CONSTRAINT [DF_RequestAlert_Sent] DEFAULT ((0)) NOT NULL,
    [SMS]            BIT      CONSTRAINT [DF_RequestAlert_SMS] DEFAULT ((0)) NOT NULL,
    [Email]          BIT      CONSTRAINT [DF_RequestAlert_Email] DEFAULT ((0)) NOT NULL,
    [UpdatedBy]      INT      NULL,
    [UpdatedOn]      DATETIME NULL,
    CONSTRAINT [PK_CaseManagementRequestAlert] PRIMARY KEY CLUSTERED ([RequestAlertID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequestAlert_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

