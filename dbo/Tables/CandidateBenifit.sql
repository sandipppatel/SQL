CREATE TABLE [dbo].[CandidateBenifit] (
    [BenifitId] INT              IDENTITY (1, 1) NOT NULL,
    [Benifit]   VARCHAR (1000)   NOT NULL,
    [ClientId]  INT              NOT NULL,
    [LinkPath]  VARCHAR (1000)   NULL,
    [LinkID]    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([BenifitId] ASC) WITH (FILLFACTOR = 90)
);


GO

