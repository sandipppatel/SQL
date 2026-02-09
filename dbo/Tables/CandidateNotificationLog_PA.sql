CREATE TABLE [dbo].[CandidateNotificationLog_PA] (
    [PowerEmailNotificationID] INT             IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT             NOT NULL,
    [Email]                    VARCHAR (255)   NULL,
    [Phone]                    VARCHAR (20)    NULL,
    [IsEmail]                  BIT             DEFAULT ((1)) NOT NULL,
    [SLAName]                  VARCHAR (100)   NOT NULL,
    [EmailSubject]             VARCHAR (500)   NULL,
    [EmailBody]                NVARCHAR (MAX)  NULL,
    [SMSBody]                  NVARCHAR (1000) NULL,
    [SentDateTime]             DATETIME        DEFAULT (getdate()) NOT NULL,
    [Status]                   VARCHAR (50)    DEFAULT ('Sent') NOT NULL,
    [ErrorMessage]             NVARCHAR (4000) NULL,
    [CreatedBy]                VARCHAR (100)   DEFAULT ('PWR') NULL,
    [CreatedOn]                DATETIME        DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([PowerEmailNotificationID] ASC)
);


GO

