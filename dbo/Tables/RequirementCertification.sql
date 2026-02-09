CREATE TABLE [dbo].[RequirementCertification] (
    [RequirementCertificationID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]              INT              NULL,
    [UserID]                     INT              NULL,
    [Certificates]               VARCHAR (MAX)    NULL,
    [CreatedDate]                DATE             NULL,
    [ModifiedDate]               DATE             NULL,
    [FlagID]                     BIT              NULL,
    [ModifiedBy]                 INT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__Requirem__E186E078DAE791E8] PRIMARY KEY CLUSTERED ([RequirementCertificationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK__Requireme__Requi__02720EDA] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK__Requireme__UserI__03663313] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

CREATE NONCLUSTERED INDEX [iX_RequirementID]
    ON [dbo].[RequirementCertification]([RequirementID] ASC) WITH (FILLFACTOR = 85);


GO

