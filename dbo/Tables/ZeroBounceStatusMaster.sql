CREATE TABLE [dbo].[ZeroBounceStatusMaster] (
    [ZeroBounceStatusID]   INT            IDENTITY (1, 1) NOT NULL,
    [ZeroBounceStatusText] NVARCHAR (150) NOT NULL,
    [CreatedDate]          DATETIME       DEFAULT (getdate()) NOT NULL,
    PRIMARY KEY CLUSTERED ([ZeroBounceStatusID] ASC),
    UNIQUE NONCLUSTERED ([ZeroBounceStatusText] ASC)
);


GO

