CREATE TABLE [dbo].[SchoolRegistrationCode] (
    [SchoolRegistrationCodeID] INT              IDENTITY (1, 1) NOT NULL,
    [RegistrationCode]         VARCHAR (255)    NULL,
    [InstitutionName]          VARCHAR (255)    NULL,
    [Address1]                 VARCHAR (200)    NULL,
    [ZIPCodeID]                INT              NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_SchoolRegistrationCode_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SchoolRegistrationCode] PRIMARY KEY CLUSTERED ([SchoolRegistrationCodeID] DESC) WITH (FILLFACTOR = 80),
    CONSTRAINT [FK_SchoolRegistrationCode_ZIPCodeMaster] FOREIGN KEY ([ZIPCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO

