CREATE TABLE [dbo].[RequirementPipeline] (
    [RequirementPipelineID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ActualRequirementID]   INT              NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_RequirementPipeline_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPipeline] PRIMARY KEY CLUSTERED ([RequirementPipelineID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementPipeline_RequirementMaster] FOREIGN KEY ([ActualRequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'It is refered to actual Requirement ID of Requirement Master.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'RequirementPipeline', @level2type = N'COLUMN', @level2name = N'ActualRequirementID';


GO

