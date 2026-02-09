CREATE TABLE [dbo].[ZeroSubmissionWithin4Hrs] (
    [AccountManager]             VARCHAR (100) NULL,
    [SDM]                        VARCHAR (100) NULL,
    [RecruiterID]                INT           NULL,
    [RecruiterName]              VARCHAR (100) NULL,
    [UserEmail]                  VARCHAR (255) NULL,
    [RequirementID]              INT           NOT NULL,
    [RequirementCode]            VARCHAR (150) NOT NULL,
    [RequirementAssigned]        INT           NOT NULL,
    [Answered]                   INT           NOT NULL,
    [CreatedDate]                DATETIME      NOT NULL,
    [RequirementAssignDate]      DATETIME      NULL,
    [ActionTakenDate]            DATETIME      NULL,
    [ZeroSubmissionWithin4Hours] INT           NULL,
    [ClientName]                 VARCHAR (100) NULL,
    [ZeroSubmissionWithin4HrsID] INT           IDENTITY (1, 1) NOT NULL,
    [IsSendNotification]         BIT           CONSTRAINT [DF__ZeroSubmi__IsSen__41754384] DEFAULT ((0)) NOT NULL
);


GO

