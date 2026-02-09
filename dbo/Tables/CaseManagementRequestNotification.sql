CREATE TABLE [dbo].[CaseManagementRequestNotification] (
    [RequestNotificationID] INT            IDENTITY (1, 1) NOT NULL,
    [RequestID]             INT            NOT NULL,
    [CreatedDate]           DATETIME       CONSTRAINT [DF_RequestNotification_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedByID]           INT            NOT NULL,
    [SMSSent]               BIT            CONSTRAINT [DF_RequestNotification_SMSSent] DEFAULT ((0)) NOT NULL,
    [EmailSent]             BIT            CONSTRAINT [DF_RequestNotification_EmailSent] DEFAULT ((0)) NOT NULL,
    [AssignedTo]            NVARCHAR (MAX) NULL,
    [OwnerID]               INT            NULL,
    [CC]                    NVARCHAR (MAX) NULL,
    [DueDate]               DATETIME       NULL,
    [CandidateID]           INT            NULL,
    [SatusID]               INT            NULL,
    [Status]                NVARCHAR (100) NULL,
    [PriorityID]            INT            NULL,
    [Priority]              NVARCHAR (100) NULL,
    [AccceptedBy]           INT            NULL,
    [RejectedBy]            INT            NULL,
    [ForwardedBy]           INT            NULL,
    [Type]                  NVARCHAR (10)  NOT NULL,
    [ForwardedReason]       NVARCHAR (MAX) NULL,
    [ForwardedTo]           NVARCHAR (MAX) NULL,
    [ForwardedCC]           NVARCHAR (MAX) NULL,
    [RejectedReason]        NVARCHAR (MAX) NULL,
    [ClientID]              INT            NULL,
    CONSTRAINT [PK_CaseManagementRequestNotification] PRIMARY KEY CLUSTERED ([RequestNotificationID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_RequestNotification_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

