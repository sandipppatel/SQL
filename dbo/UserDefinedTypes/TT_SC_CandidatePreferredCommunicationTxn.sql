CREATE TYPE [dbo].[TT_SC_CandidatePreferredCommunicationTxn] AS TABLE (
    [PreferredCommunicationID] INT           NOT NULL,
    [IsEmail]                  BIT           NOT NULL,
    [IsSMS]                    BIT           NOT NULL,
    [IsBrowser]                BIT           NOT NULL,
    [Reason]                   VARCHAR (MAX) NULL);


GO

