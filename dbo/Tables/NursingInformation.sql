CREATE TABLE [dbo].[NursingInformation] (
    [NursingInformationID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IsRegisteredNurse]        BIT              CONSTRAINT [DF_Table_1_IsRegisteredNurse(RN)] DEFAULT ((0)) NOT NULL,
    [LicenseNumber]            VARCHAR (200)    NULL,
    [LicenseExpirationDate]    DATETIME         NULL,
    [BackgroundAndDrugCheckID] INT              NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_NursingInformation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_NursingInformation] PRIMARY KEY CLUSTERED ([NursingInformationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_NursingInformation_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO

