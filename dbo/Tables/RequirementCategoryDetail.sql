CREATE TABLE [dbo].[RequirementCategoryDetail] (
    [RequirementCategoryDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementClientCategory]   VARCHAR (500)    NOT NULL,
    [RequirementID]               INT              NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [ModifiedDate]                DATETIME         NULL,
    [ModifiedBy]                  INT              NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_RequirementCategoryDetail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementCategoryType] PRIMARY KEY CLUSTERED ([RequirementCategoryDetailID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementCategoryDetail_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[RequirementCategoryDetail]([RequirementID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

