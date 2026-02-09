CREATE TABLE [dbo].[UserEmailNotificationHistorytxn] (
    [NotificationID]            INT             IDENTITY (1, 1) NOT NULL,
    [SelectionId]               INT             NOT NULL,
    [ActionDateTime]            DATETIME        DEFAULT (getdate()) NOT NULL,
    [EmailNotificationToUserId] INT             NOT NULL,
    [SenderID]                  INT             NULL,
    [ReceiverEmail]             VARCHAR (255)   NULL,
    [IsAMValidation]            BIT             NULL,
    [IsSDMValidation]           BIT             NULL,
    [SenderName]                VARCHAR (50)    NULL,
    [DisplayReceiverName]       VARCHAR (50)    NULL,
    [BillRateFromClient]        DECIMAL (10, 2) NULL,
    [PayRateToCandidate]        DECIMAL (10, 2) NULL,
    [PortalNameID]              VARCHAR (255)   NULL,
    PRIMARY KEY CLUSTERED ([NotificationID] ASC) WITH (FILLFACTOR = 90)
);


GO

