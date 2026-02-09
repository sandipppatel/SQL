CREATE TABLE [dbo].[TerminationContractLetterTxn] (
    [TerminatonID]                    INT              IDENTITY (1, 1) NOT NULL,
    [ContractName]                    VARCHAR (50)     NOT NULL,
    [LetterText]                      VARCHAR (MAX)    NOT NULL,
    [SelectionID]                     INT              NOT NULL,
    [EmploymentProjectStatusMasterID] INT              NOT NULL,
    [CompanyID]                       TINYINT          NOT NULL,
    [EmailToCandidateID]              INT              NULL,
    [CreatedBy]                       INT              NULL,
    [CreatedDate]                     DATETIME         NULL,
    [ModifiedBy]                      INT              NULL,
    [ModifiedDate]                    DATETIME         NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TerminationContractLetterTxn] PRIMARY KEY CLUSTERED ([TerminatonID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_TerminationContractLetterTxn_EmploymentProjectStatusMaster] FOREIGN KEY ([EmploymentProjectStatusMasterID]) REFERENCES [dbo].[EmploymentProjectStatusMaster] ([EmploymentProjectStatusMasterID]),
    CONSTRAINT [FK_TerminationContractLetterTxn_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID])
);


GO

