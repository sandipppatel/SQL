CREATE TABLE [dbo].[nexiJobRequirementFetchLog] (
    [RequirementID] INT           NOT NULL,
    [LastFetchedAt] DATETIME      DEFAULT (getdate()) NULL,
    [Status]        NVARCHAR (50) DEFAULT ('pending') NULL,
    [RetryCount]    INT           DEFAULT ((0)) NULL,
    PRIMARY KEY CLUSTERED ([RequirementID] ASC),
    FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[nexiJobRequirements] ([RequirementID])
);


GO

