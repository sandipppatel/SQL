CREATE TABLE [dbo].[CandidateTestResult] (
    [CandidateTestID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TestResult]        NVARCHAR (MAX)   NULL,
    [Rating]            VARCHAR (50)     NULL,
    [Comment]           VARCHAR (MAX)    NULL,
    [CandidateID]       INT              NOT NULL,
    [TestName]          VARCHAR (500)    NULL,
    [TestDate]          DATETIME         NULL,
    [ElapsedTime]       VARCHAR (20)     NULL,
    [QuestionsCorrect]  VARCHAR (50)     NULL,
    [PercentCorrect]    VARCHAR (10)     NULL,
    [PercentileRanking] VARCHAR (10)     NULL,
    [GlobalAverage]     VARCHAR (10)     NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_CandidateTestResult_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateTestResult] PRIMARY KEY CLUSTERED ([CandidateTestID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateTestResult_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CandidateTestResult_CandidateID]
    ON [dbo].[CandidateTestResult]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

