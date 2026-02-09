CREATE TABLE [dbo].[RequirementVisa] (
    [RequirementVisaID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [VisaID]            INT              NOT NULL,
    [RequirementID]     INT              NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_RequirementVisa_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [VisaComment]       VARCHAR (MAX)    NULL,
    [CreatedDate]       DATETIME         NULL,
    [CreatedBy]         INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [ModifiedBy]        INT              NULL,
    CONSTRAINT [PK_RequirementVisa] PRIMARY KEY CLUSTERED ([RequirementVisaID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementVisa_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementVisa_VisaMaster] FOREIGN KEY ([VisaID]) REFERENCES [dbo].[VisaMaster] ([VisaID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementVisa_RequirementID]
    ON [dbo].[RequirementVisa]([RequirementID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

