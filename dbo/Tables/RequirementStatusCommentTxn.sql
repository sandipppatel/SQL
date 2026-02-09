CREATE TABLE [dbo].[RequirementStatusCommentTxn] (
    [RequirementStatusCommentTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]                 INT              NOT NULL,
    [StatusID]                      INT              NOT NULL,
    [Comment]                       VARCHAR (MAX)    NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_RequirementStatusCommentTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CreatedBy]                     INT              NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF__RequirementStatusCommentTxn__Creat__2B5F6B28] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementStatusCommentTxn] PRIMARY KEY CLUSTERED ([RequirementStatusCommentTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementStatusCommentTxn_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID]),
    CONSTRAINT [FK_RequirementStatusCommentTxn_StatusMaster] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[StatusMaster] ([StatusID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID_CompanyID]
    ON [dbo].[RequirementStatusCommentTxn]([RequirementID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

