CREATE TABLE [dbo].[VendorMailSent] (
    [VendorMailSentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MailTo]           VARCHAR (255)    NULL,
    [Subject]          VARCHAR (500)    NULL,
    [MailFrom]         VARCHAR (255)    NULL,
    [Mailcc]           VARCHAR (MAX)    NULL,
    [MailBcc]          VARCHAR (MAX)    NULL,
    [MailBody]         VARCHAR (MAX)    NULL,
    [SentDate]         DATETIME         NULL,
    [FromTitle]        VARCHAR (255)    NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_VendorMailSent_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKVendorMailSent] PRIMARY KEY CLUSTERED ([VendorMailSentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

