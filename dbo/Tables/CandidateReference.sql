CREATE TABLE [dbo].[CandidateReference] (
    [CandidateRefID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContactPerson]   VARCHAR (100)    NULL,
    [RefFromCompany]  VARCHAR (400)    NULL,
    [Designation]     VARCHAR (100)    NULL,
    [ContactNumber]   VARCHAR (15)     NULL,
    [ExtensionNumber] VARCHAR (6)      NULL,
    [RefEmail]        VARCHAR (255)    NULL,
    [YearsKnown]      NUMERIC (5, 2)   NULL,
    [IsRefChecked]    BIT              CONSTRAINT [DF_CandidateRef_IsRefChecked] DEFAULT ((0)) NOT NULL,
    [RefTypeID]       INT              NOT NULL,
    [RefNotes]        VARCHAR (255)    NULL,
    [CandidateID]     INT              NOT NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_CandidateReference_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRef] PRIMARY KEY CLUSTERED ([CandidateRefID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateReference_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateReference_RefTypeMaster] FOREIGN KEY ([RefTypeID]) REFERENCES [dbo].[RefTypeMaster] ([RefTypeID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateReference_CandidateID]
    ON [dbo].[CandidateReference]([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

