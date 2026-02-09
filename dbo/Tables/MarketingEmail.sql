CREATE TABLE [dbo].[MarketingEmail] (
    [MarketingEmailId]  INT              IDENTITY (1, 1) NOT NULL,
    [DisplayUserName]   VARCHAR (500)    NULL,
    [Email]             VARCHAR (255)    NOT NULL,
    [WorkPhone]         VARCHAR (25)     NULL,
    [CompanyName]       VARCHAR (250)    NOT NULL,
    [CompanyWebSite]    VARCHAR (255)    NULL,
    [AboutCompany]      VARCHAR (MAX)    NULL,
    [Address]           VARCHAR (255)    NOT NULL,
    [ZipCode]           NVARCHAR (12)    NULL,
    [AuthorizedOfficer] VARCHAR (255)    NULL,
    [DailyContact]      VARCHAR (255)    NULL,
    [LinkedInProfile]   VARCHAR (255)    NULL,
    [UserId]            INT              NULL,
    [FromEmailID]       INT              CONSTRAINT [DF_MarketingEmail_FromEmailID] DEFAULT ((1)) NOT NULL,
    [EmailSubject]      VARCHAR (1000)   NOT NULL,
    [EmailSentDate]     DATETIME         CONSTRAINT [DF_MarketingEmail_EmailSentDate] DEFAULT (getdate()) NOT NULL,
    [EmailReadDate]     DATETIME         NULL,
    [IsMailSent]        BIT              CONSTRAINT [DF_MarketingEmail_IsMailSent] DEFAULT ((0)) NOT NULL,
    [IsAttempt]         INT              CONSTRAINT [DF_MarketingEmail_IsAttempt] DEFAULT ((0)) NOT NULL,
    [EnrollLink]        VARCHAR (500)    NULL,
    [TemplateID]        INT              NOT NULL,
    [EncryptEmail]      VARCHAR (2000)   NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MarketingEmail] PRIMARY KEY CLUSTERED ([MarketingEmailId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

