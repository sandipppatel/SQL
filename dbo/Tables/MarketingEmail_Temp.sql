CREATE TABLE [dbo].[MarketingEmail_Temp] (
    [MarketingEmailId]  INT              IDENTITY (1, 1) NOT NULL,
    [DisplayUserName]   VARCHAR (500)    NULL,
    [Email]             VARCHAR (255)    NULL,
    [WorkPhone]         VARCHAR (25)     NULL,
    [CompanyName]       VARCHAR (500)    NULL,
    [CompanyWebSite]    VARCHAR (255)    NULL,
    [AboutCompany]      VARCHAR (MAX)    NULL,
    [Address]           VARCHAR (5000)   NULL,
    [ZipCode]           NVARCHAR (12)    NULL,
    [AuthorizedOfficer] VARCHAR (255)    NULL,
    [DailyContact]      VARCHAR (255)    NULL,
    [LinkedInProfile]   VARCHAR (255)    NULL,
    [UserId]            INT              NULL,
    [FromEmailID]       INT              CONSTRAINT [DF_MarketingEmailtemp_FromEmailID] DEFAULT ((1)) NOT NULL,
    [EmailSubject]      VARCHAR (50)     NOT NULL,
    [EmailSentDate]     DATETIME         CONSTRAINT [DF_MarketingEmailTemp_EmailSentDate] DEFAULT (getdate()) NOT NULL,
    [EmailReadDate]     DATETIME         NULL,
    [IsMailSent]        BIT              CONSTRAINT [DF_MarketingEmailtemp_IsMailSent] DEFAULT ((0)) NOT NULL,
    [IsAttempt]         INT              CONSTRAINT [DF_MarketingEmailtemp_IsAttempt] DEFAULT ((0)) NOT NULL,
    [EnrollLink]        VARCHAR (500)    NULL,
    [TemplateID]        INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MarketingEmail_temp] PRIMARY KEY CLUSTERED ([MarketingEmailId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

