CREATE TABLE [dbo].[ReferralJobFairMaster] (
    [ReferralJobFairMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                    NVARCHAR (500)   NOT NULL,
    [IsActive]                BIT              CONSTRAINT [DF_ReferralJobFairMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReferralJobFairMaster] PRIMARY KEY CLUSTERED ([ReferralJobFairMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

