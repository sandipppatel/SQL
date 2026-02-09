CREATE TABLE [dbo].[RequirementPipelineTxn] (
    [RequirementPipelineTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementPipelineID]    INT              NOT NULL,
    [PipeLinedRequirementID]   INT              NOT NULL,
    [IsActive]                 BIT              CONSTRAINT [df_RequirementPipelineTxn_IsActive] DEFAULT ((0)) NOT NULL,
    [CreatedBy]                INT              NOT NULL,
    [CreatedDate]              DATETIME         CONSTRAINT [df_RequirementPipelineTxn_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_RequirementPipelineTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPipelineTxn] PRIMARY KEY CLUSTERED ([RequirementPipelineTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementPipelineTxn_RequirementMaster] FOREIGN KEY ([PipeLinedRequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementPipelineTxn_RequirementPipeline] FOREIGN KEY ([RequirementPipelineID]) REFERENCES [dbo].[RequirementPipeline] ([RequirementPipelineID]),
    CONSTRAINT [FK_RequirementPipelineTxn_UserMaster] FOREIGN KEY ([CreatedBy]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'It is refered to new created a pipeline requirement id of requirement master.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'RequirementPipelineTxn', @level2type = N'COLUMN', @level2name = N'PipeLinedRequirementID';


GO

