CREATE TABLE [dbo].[TimeCardMaster] (
    [TimecardID]       INT IDENTITY (1, 1) NOT NULL,
    [TimeCardClientID] INT NOT NULL,
    [MemberTypeID]     INT NOT NULL,
    [MemberID]         INT NOT NULL,
    PRIMARY KEY CLUSTERED ([TimecardID] ASC) WITH (FILLFACTOR = 85),
    FOREIGN KEY ([MemberTypeID]) REFERENCES [dbo].[MemberTypeMaster] ([MemberTypeID])
);


GO

