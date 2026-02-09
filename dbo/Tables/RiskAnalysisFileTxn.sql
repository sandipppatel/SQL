CREATE TABLE [dbo].[RiskAnalysisFileTxn] (
    [RiskAnalyisFileTxnID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RiskAnalyisID]        INT              NOT NULL,
    [FileName]             VARCHAR (255)    NOT NULL,
    [FileType]             VARCHAR (255)    NOT NULL,
    [FileExtension]        VARCHAR (255)    NOT NULL,
    [FileContent]          VARBINARY (MAX)  NOT NULL,
    [CompanyID]            TINYINT          CONSTRAINT [DF_RiskAnalysisFileTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RiskAnalysisFileTxn] PRIMARY KEY CLUSTERED ([RiskAnalyisFileTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [fk_RiskAnalysisFileTxn_RiskAnalysis] FOREIGN KEY ([RiskAnalyisID]) REFERENCES [dbo].[RiskAnalysis] ([RiskAnalyisID])
);


GO

