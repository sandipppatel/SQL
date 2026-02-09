CREATE TABLE [dbo].[RequirementIntakeCallTxn] (
    [IntakeCallTxnID]                INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]                  INT              NOT NULL,
    [IntakeCallOrSpotlightCallNotes] VARCHAR (MAX)    NOT NULL,
    [CompanyID]                      TINYINT          NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementIntakeCallTxn] PRIMARY KEY CLUSTERED ([IntakeCallTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[RequirementIntakeCallTxn]([RequirementID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

