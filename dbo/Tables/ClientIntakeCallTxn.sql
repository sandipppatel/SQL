CREATE TABLE [dbo].[ClientIntakeCallTxn] (
    [IntakeCallTxnID]                INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                       INT              NOT NULL,
    [IntakeCallOrSpotlightCallNotes] VARCHAR (MAX)    NOT NULL,
    [CompanyID]                      TINYINT          NOT NULL,
    [CreatedBy]                      INT              NULL,
    [CreatedDate]                    DATETIME         NOT NULL,
    [ModifiedBy]                     INT              NULL,
    [ModifiedDate]                   DATETIME         NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientIntakeCallTxn] PRIMARY KEY CLUSTERED ([IntakeCallTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

