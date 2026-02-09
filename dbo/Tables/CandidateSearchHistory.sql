CREATE TABLE [dbo].[CandidateSearchHistory] (
    [CandidateSearchHistoryID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]              INT              NOT NULL,
    [SearchKeywords]           VARCHAR (500)    NULL,
    [NoOfTimeSearch]           TINYINT          NULL,
    [SearchedOn]               DATETIME         CONSTRAINT [DF_CandidateSearchHistory_SearchedOn] DEFAULT (getdate()) NULL,
    [DeviceID]                 VARCHAR (1)      NULL,
    [Zipcode]                  NVARCHAR (2000)  NULL,
    [Miles]                    INT              NULL,
    [Cities]                   VARCHAR (MAX)    NULL,
    [States]                   VARCHAR (MAX)    NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_CandidateSearchHistory_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CountryID]                INT              NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    [Countries]                NVARCHAR (1000)  NULL,
    CONSTRAINT [PK_CandidateSearchHistory] PRIMARY KEY CLUSTERED ([CandidateSearchHistoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateSearchHistory_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

