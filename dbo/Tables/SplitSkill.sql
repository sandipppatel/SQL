CREATE TABLE [dbo].[SplitSkill] (
    [SplitID]   INT              IDENTITY (1, 1) NOT NULL,
    [value]     VARCHAR (500)    NULL,
    [CompanyID] TINYINT          CONSTRAINT [DF_SplitSkill_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL
);


GO

