CREATE TABLE [dbo].[nexiJobRequirements] (
    [RequirementID]        INT            NOT NULL,
    [RawJobDescription]    NVARCHAR (MAX) NOT NULL,
    [ParsedJobDescription] NVARCHAR (MAX) NULL,
    [CreatedAt]            DATETIME       DEFAULT (getdate()) NULL,
    [UpdatedAt]            DATETIME       DEFAULT (getdate()) NULL,
    PRIMARY KEY CLUSTERED ([RequirementID] ASC)
);


GO

