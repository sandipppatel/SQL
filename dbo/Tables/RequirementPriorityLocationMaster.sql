CREATE TABLE [dbo].[RequirementPriorityLocationMaster] (
    [RequirementPriorityLocationID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [LocationName]                  VARCHAR (50)     NULL,
    [Points]                        INT              NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_RequirementPriorityLocationMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPriorityLocationMaster] PRIMARY KEY CLUSTERED ([RequirementPriorityLocationID] ASC) WITH (FILLFACTOR = 90)
);


GO

