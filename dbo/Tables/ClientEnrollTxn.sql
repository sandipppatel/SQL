CREATE TABLE [dbo].[ClientEnrollTxn] (
    [ClientEnrollTxnID]   INT              IDENTITY (1, 1) NOT NULL,
    [ClientContactTxnID]  INT              NOT NULL,
    [ClientID]            INT              NOT NULL,
    [HireIndividual]      INT              NOT NULL,
    [HireIndividualOther] VARCHAR (255)    NULL,
    [JobWork]             VARCHAR (20)     NOT NULL,
    [JobDuration]         VARCHAR (20)     NOT NULL,
    [WannaJoin]           BIT              DEFAULT ((0)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientEnrollTxn] PRIMARY KEY CLUSTERED ([ClientEnrollTxnID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ClientEnrollTxn_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

