CREATE TABLE [dbo].[ClientLinkedInProfileTxn] (
    [ClientLinkedInProfileTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                   INT              NOT NULL,
    [LinkedInProfile]            VARCHAR (1000)   NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ClientLinkedInProfileTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK__ClientLin__Clien__62586A1C] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

