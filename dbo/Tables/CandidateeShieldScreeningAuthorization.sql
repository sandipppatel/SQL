CREATE TABLE [dbo].[CandidateeShieldScreeningAuthorization] (
    [ShieldScreeningAuthorizationID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [Name]                           VARCHAR (50)     NULL,
    [PrintedFullName]                VARCHAR (100)    NULL,
    [CurrentEmployeeContact]         VARCHAR (100)    NULL,
    [CurrentEmployeeNotContact]      VARCHAR (100)    NULL,
    [SummaryRight]                   VARCHAR (200)    NULL,
    [Email]                          VARCHAR (255)    NULL,
    [EmailInitial]                   VARCHAR (255)    NULL,
    [MailingAddress]                 VARCHAR (255)    NULL,
    [SSN]                            VARCHAR (255)    NULL,
    [DOB]                            DATETIME         NULL,
    [LicenseNo]                      VARCHAR (255)    NULL,
    [StateIssuer]                    VARCHAR (100)    NULL,
    [CompanyID]                      INT              NOT NULL,
    [Acknowledged]                   VARCHAR (500)    NULL,
    [FileName]                       VARCHAR (50)     NULL,
    [FileContent]                    VARBINARY (MAX)  NULL,
    [DocumentExtension]              VARCHAR (10)     NULL,
    [DocumentType]                   VARCHAR (255)    NULL,
    [CreatedDate]                    DATETIME         NULL,
    [PrimarySignature]               VARCHAR (MAX)    NULL,
    [SecondarySignature]             VARCHAR (MAX)    NULL,
    [SelectionID]                    INT              NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    [SSNText]                        VARCHAR (250)    NULL,
    CONSTRAINT [PK_CandidateeShieldScreeningAuthorization] PRIMARY KEY CLUSTERED ([ShieldScreeningAuthorizationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateeShieldScreeningAuthorization_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

