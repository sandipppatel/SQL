CREATE TABLE [dbo].[CaseManagementRequestActivity] (
    [RequestActivityID] INT            IDENTITY (1, 1) NOT NULL,
    [RequestID]         INT            NOT NULL,
    [CreatedBy]         INT            NOT NULL,
    [CreatedOn]         DATETIME       CONSTRAINT [DF_RequestActivity_CreatedOn] DEFAULT (getdate()) NOT NULL,
    [Description]       NVARCHAR (MAX) NULL,
    [Type]              SMALLINT       NOT NULL,
    [IP]                VARCHAR (30)   NOT NULL,
    CONSTRAINT [PK_CaseManagementRequestActivity] PRIMARY KEY CLUSTERED ([RequestActivityID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_RequestActivity_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

