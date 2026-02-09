CREATE TABLE [dbo].[ReferralSocialMediaMaster] (
    [ReferralSocialMediaMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                        NVARCHAR (500)   NOT NULL,
    [IsActive]                    BIT              CONSTRAINT [DF_ReferralSocialMediaMaster_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReferralSocialMediaMaster] PRIMARY KEY CLUSTERED ([ReferralSocialMediaMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

