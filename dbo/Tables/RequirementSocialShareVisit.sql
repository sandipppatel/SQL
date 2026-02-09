CREATE TABLE [dbo].[RequirementSocialShareVisit] (
    [RequirementSocialShareVisitID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]                 INT              NULL,
    [ShareWith]                     VARCHAR (20)     NULL,
    [TypeOfCampaign]                VARCHAR (20)     NULL,
    [ShareDate]                     DATETIME         NULL,
    [VisitDate]                     DATETIME         NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_RequirementSocialShareVisit_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementSocialShareVisit] PRIMARY KEY CLUSTERED ([RequirementSocialShareVisitID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

