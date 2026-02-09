CREATE TABLE [dbo].[RequirementJobDescOverWriteKeywords] (
    [OverWriteKeywordID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]      INT              NOT NULL,
    [OverWriteKeyword]   VARCHAR (MAX)    NOT NULL,
    [UserID]             INT              NOT NULL,
    [AllowedDate]        DATETIME         NOT NULL,
    [TextType]           INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_RequirementJobDescOverWriteKeywords_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementJobDescOverWriteKeywords] PRIMARY KEY CLUSTERED ([OverWriteKeywordID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementJobDescOverWriteKeywords_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID_TextType]
    ON [dbo].[RequirementJobDescOverWriteKeywords]([RequirementID] ASC, [TextType] ASC) WITH (FILLFACTOR = 85);


GO

