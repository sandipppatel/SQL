CREATE TABLE [dbo].[CaseManagementRequestDetail] (
    [RequestDetailID] INT            IDENTITY (1, 1) NOT NULL,
    [RequestID]       INT            NOT NULL,
    [Key]             INT            NOT NULL,
    [Value]           NVARCHAR (MAX) NULL,
    [CreatedBy]       INT            NOT NULL,
    [CreatedOn]       DATETIME       NOT NULL,
    [UpdatedBy]       INT            NULL,
    [UpdatedOn]       DATETIME       NULL,
    CONSTRAINT [PK_CaseManagementRequestDetail] PRIMARY KEY CLUSTERED ([RequestDetailID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_RequestDetail_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

