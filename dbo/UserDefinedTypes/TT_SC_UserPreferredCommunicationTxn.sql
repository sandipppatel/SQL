CREATE TYPE [dbo].[TT_SC_UserPreferredCommunicationTxn] AS TABLE (
    [PreferredCommunicationID] INT NOT NULL,
    [IsEmail]                  BIT NOT NULL,
    [IsSMS]                    BIT NOT NULL,
    [IsBrowser]                BIT NOT NULL);


GO

