CREATE TABLE [dbo].[CandidateTestResultKenexa] (
    [ResultID]          INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]       INT              NOT NULL,
    [TestName]          VARCHAR (500)    NULL,
    [TestDate]          DATETIME         NULL,
    [ElapsedTime]       VARCHAR (20)     NULL,
    [QuestionsCorrect]  VARCHAR (50)     NULL,
    [PercentCorrect]    VARCHAR (10)     NULL,
    [PercentileRanking] VARCHAR (10)     NULL,
    [GlobalAverage]     VARCHAR (10)     NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_CandidateTestResultKenexa_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateTestResultKenexa] PRIMARY KEY CLUSTERED ([ResultID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateTestResultKenexa_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

