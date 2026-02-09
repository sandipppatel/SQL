CREATE TABLE [dbo].[AdmittedToCrime] (
    [AdmittedToCrimeID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IsAdmittedToCrime]        BIT              NOT NULL,
    [BackgroundAndDrugCheckID] INT              NOT NULL,
    [Address1]                 VARCHAR (200)    NULL,
    [ZIPCodeID]                INT              NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_AdmittedToCrime_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AdmittedToCrime] PRIMARY KEY CLUSTERED ([AdmittedToCrimeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_AdmittedToCrime_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID]),
    CONSTRAINT [FK_AdmittedToCrime_ZipCodeID] FOREIGN KEY ([ZIPCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO

