CREATE TABLE [dbo].[SendRateUpdateEmailNotificationTxn] (
    [NotificationID]            INT           IDENTITY (1, 1) NOT NULL,
    [SelectionID]               INT           NULL,
    [ActionDateTime]            DATETIME      NULL,
    [EmailNotificationToUserId] INT           NULL,
    [SenderID]                  INT           NULL,
    [ReceiverID]                VARCHAR (255) NULL,
    [BillRateFromClient]        DECIMAL (18)  NULL,
    [PayRateToCandidate]        DECIMAL (18)  NULL,
    [IsDirectorValidation]      BIT           NULL,
    [CommentbyDirector]         VARCHAR (MAX) NULL,
    [SubmissionStatus]          INT           NULL,
    [LastModifiedon]            DATETIME      NULL,
    [IsDSDValidation]           BIT           NULL,
    PRIMARY KEY CLUSTERED ([NotificationID] ASC) WITH (FILLFACTOR = 90)
);


GO

