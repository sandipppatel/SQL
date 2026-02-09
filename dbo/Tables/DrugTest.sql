CREATE TABLE [dbo].[DrugTest] (
    [DrugTestID]               INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [BackgroundAndDrugCheckID] INT              NOT NULL,
    [DrugSpecimenNumber]       VARCHAR (250)    NULL,
    [LaboratoryName]           VARCHAR (500)    NULL,
    [DrugTestComment]          VARCHAR (MAX)    NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_DrugTest_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DrugTest] PRIMARY KEY CLUSTERED ([DrugTestID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_DrugTest_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO

