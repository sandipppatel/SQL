CREATE TABLE [dbo].[RequirementPortalVisitLog] (
    [RequirementPortalVisitLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]               INT              NULL,
    [CandidateSourceTxnID]        VARCHAR (20)     NULL,
    [VisitDate]                   DATETIME         DEFAULT (getdate()) NULL,
    [IPAddress]                   VARCHAR (30)     NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPortalVisitLog] PRIMARY KEY CLUSTERED ([RequirementPortalVisitLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

