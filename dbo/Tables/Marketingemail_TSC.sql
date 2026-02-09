CREATE TABLE [dbo].[Marketingemail_TSC] (
    [SPNAme]              VARCHAR (100)    NOT NULL,
    [Email]               VARCHAR (255)    NOT NULL,
    [ContactNumber]       VARCHAR (1000)   NULL,
    [ClientName]          VARCHAR (250)    NULL,
    [CompanyURL]          VARCHAR (500)    NULL,
    [AboutCompany]        TEXT             NULL,
    [Address1]            VARCHAR (200)    NULL,
    [ZipCode]             VARCHAR (10)     NULL,
    [AuthorizedOfficer]   VARCHAR (150)    NULL,
    [DailyContactPerson]  VARCHAR (150)    NULL,
    [LinkedinProfileLink] VARCHAR (250)    NULL,
    [UserId]              INT              NOT NULL,
    [FromEmailID]         INT              NOT NULL,
    [EmailSubject]        VARCHAR (81)     NOT NULL,
    [EmailSentDate]       DATETIME         NOT NULL,
    [EmailReadDate]       INT              NULL,
    [IsMailSent]          INT              NOT NULL,
    [IsAttempt]           INT              NOT NULL,
    [EnrollLink]          INT              NULL,
    [TemplateID]          INT              NOT NULL,
    [EncryptEmail]        INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

