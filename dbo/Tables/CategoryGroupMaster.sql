CREATE TABLE [dbo].[CategoryGroupMaster] (
    [CategoryGroupID]   INT          NOT NULL,
    [CategoryGroupName] VARCHAR (50) NOT NULL,
    PRIMARY KEY CLUSTERED ([CategoryGroupID] ASC) WITH (FILLFACTOR = 90)
);


GO

