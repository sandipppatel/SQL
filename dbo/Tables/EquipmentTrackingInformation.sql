CREATE TABLE [dbo].[EquipmentTrackingInformation] (
    [EquipmentTrackingInformationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [IsEquipmentNeeded]              BIT              NOT NULL,
    [EquipmentDetail]                VARCHAR (MAX)    NULL,
    [BackgroundAndDrugCheckID]       INT              NOT NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_EquipmentTrackingInformation_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EquipmentTrackingInformation] PRIMARY KEY CLUSTERED ([EquipmentTrackingInformationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EquipmentTrackingInformation_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID])
);


GO

