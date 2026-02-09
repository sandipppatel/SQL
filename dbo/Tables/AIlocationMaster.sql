CREATE TABLE [dbo].[AIlocationMaster] (
    [LocationID]  INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID] INT              NOT NULL,
    [Address]     NVARCHAR (500)   NULL,
    [Street]      VARCHAR (50)     NULL,
    [ZIPCode]     VARCHAR (20)     NULL,
    [City]        VARCHAR (50)     NULL,
    [State]       VARCHAR (50)     NULL,
    [Country]     VARCHAR (50)     NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([LocationID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

