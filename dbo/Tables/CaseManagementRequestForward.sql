CREATE TABLE [dbo].[CaseManagementRequestForward] (
    [RequestForwardID] INT            IDENTITY (1, 1) NOT NULL,
    [RequestID]        INT            NOT NULL,
    [Reason]           NVARCHAR (MAX) NOT NULL,
    [ReasonOther]      NVARCHAR (MAX) NULL,
    [To]               NVARCHAR (MAX) NOT NULL,
    [CC]               NVARCHAR (MAX) NULL,
    [CreatedBy]        INT            NOT NULL,
    [CreatedOn]        DATETIME       CONSTRAINT [DF_RequestForward_CreatedOn] DEFAULT (getdate()) NOT NULL,
    CONSTRAINT [PK_CaseManagementRequestForward] PRIMARY KEY CLUSTERED ([RequestForwardID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequestForward_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

