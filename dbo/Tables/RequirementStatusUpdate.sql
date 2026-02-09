CREATE TABLE [dbo].[RequirementStatusUpdate] (
    [RequirementStatusUpdateID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]             INT              NULL,
    [PriorityID]                INT              NOT NULL,
    [TLRemarks]                 VARCHAR (MAX)    NOT NULL,
    [AMRemarks]                 VARCHAR (MAX)    NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedDate]               DATETIME         CONSTRAINT [DF_RequirementStatusUpdate_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                INT              NULL,
    [ModifedDate]               DATETIME         NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_RequirementStatusUpdate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementStatusUpdate] PRIMARY KEY CLUSTERED ([RequirementStatusUpdateID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementStatusUpdate_PriorityMaster] FOREIGN KEY ([PriorityID]) REFERENCES [dbo].[PriorityMaster] ([PriorityID]),
    CONSTRAINT [FK_RequirementStatusUpdate_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

