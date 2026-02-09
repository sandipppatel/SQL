CREATE TABLE [dbo].[RequirementSocialShare] (
    [RequirementSocialShareID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]            INT              NULL,
    [CandidateID]              INT              NULL,
    [IsRegister]               BIT              CONSTRAINT [DF_RequirementSocialShare_IsRegister] DEFAULT ((0)) NOT NULL,
    [ShareWith]                VARCHAR (20)     NULL,
    [TypeOfCampaign]           VARCHAR (20)     NULL,
    [ShareDate]                DATETIME         NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_RequirementSocialShare_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__RequirementSocialShare] PRIMARY KEY CLUSTERED ([RequirementSocialShareID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementSocialShare_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

