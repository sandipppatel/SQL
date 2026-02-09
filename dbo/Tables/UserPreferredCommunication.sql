CREATE TABLE [dbo].[UserPreferredCommunication] (
    [UserPreferredCommunicationID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]                       INT              NOT NULL,
    [IsEmail]                      BIT              NULL,
    [IsPhone]                      BIT              NULL,
    [IsSMS]                        BIT              NULL,
    [LinkID]                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserPreferredCommunication] PRIMARY KEY CLUSTERED ([UserPreferredCommunicationID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_UserPreferredCommunication_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

