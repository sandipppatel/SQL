CREATE TABLE [dbo].[RegisterReferralMaster] (
    [RegisterReferralMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                     NVARCHAR (500)   NOT NULL,
    [IsActive]                 BIT              CONSTRAINT [DF_RegisterReferralMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RegisterReferralMaster] PRIMARY KEY CLUSTERED ([RegisterReferralMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

