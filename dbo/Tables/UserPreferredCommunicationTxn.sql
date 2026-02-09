CREATE TABLE [dbo].[UserPreferredCommunicationTxn] (
    [UserPreferredCommunicationTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                          INT              NOT NULL,
    [PreferredCommunicationID]        INT              NOT NULL,
    [IsEmail]                         BIT              NOT NULL,
    [IsSMS]                           BIT              NOT NULL,
    [IsBrowser]                       BIT              NOT NULL,
    [CompanyID]                       INT              NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserPreferredCommunicationTxn] PRIMARY KEY CLUSTERED ([UserPreferredCommunicationTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserPreferredCommunicationTxn_PreferredCommunicationMaster] FOREIGN KEY ([PreferredCommunicationID]) REFERENCES [dbo].[PreferredCommunicationMaster] ([PreferredCommunicationID]),
    CONSTRAINT [FK_UserPreferredCommunicationTxn_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

