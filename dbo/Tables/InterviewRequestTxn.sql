CREATE TABLE [dbo].[InterviewRequestTxn] (
    [InterviewRequestTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [InterviewID]           INT              NOT NULL,
    [RequestedBy]           INT              NOT NULL,
    [RequestedDate]         DATETIME         NOT NULL,
    [ApprovedBy]            INT              NULL,
    [ApprovedDate]          DATETIME         NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [RequestStatus]         INT              NOT NULL,
    [Comment]               VARCHAR (500)    NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([InterviewRequestTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_InterviewRequestTxn_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK_InterviewRequestTxn_UserMaster] FOREIGN KEY ([RequestedBy]) REFERENCES [dbo].[UserMaster] ([UserID]),
    CONSTRAINT [FK_InterviewRequestTxn_UserMaster_Approver] FOREIGN KEY ([ApprovedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

