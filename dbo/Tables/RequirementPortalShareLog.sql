CREATE TABLE [dbo].[RequirementPortalShareLog] (
    [RequirementPortalShareLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [RequirementID]               INT              NULL,
    [CandidateID]                 INT              NULL,
    [IsRegister]                  BIT              NULL,
    [CandidateSourceTxnID]        VARCHAR (20)     NULL,
    [RegisteredDate]              DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementPortalShareLog] PRIMARY KEY CLUSTERED ([RequirementPortalShareLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

