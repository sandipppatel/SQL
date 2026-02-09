CREATE TABLE [dbo].[SACandidateJourny] (
    [CandidateJournyID] INT              IDENTITY (1, 1) NOT NULL,
    [FirstName]         VARCHAR (50)     NULL,
    [LastName]          VARCHAR (50)     NULL,
    [Email]             NVARCHAR (250)   NULL,
    [City]              VARCHAR (50)     NULL,
    [State]             VARCHAR (50)     NULL,
    [Country]           VARCHAR (50)     NULL,
    [CreatedDate]       DATETIME         NULL,
    [ClickURL]          NVARCHAR (550)   NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__SACandid__BA1AF220D3494E08] PRIMARY KEY CLUSTERED ([CandidateJournyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

