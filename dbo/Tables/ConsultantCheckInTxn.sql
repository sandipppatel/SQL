CREATE TABLE [dbo].[ConsultantCheckInTxn] (
    [CheckInID]        INT              IDENTITY (1, 1) NOT NULL,
    [OfferAccepetedID] INT              NOT NULL,
    [CandidateID]      INT              NOT NULL,
    [IsNotCheckIn]     BIT              NOT NULL,
    [CreatedDate]      DATETIME         NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ConsultantCheckInTxn] PRIMARY KEY CLUSTERED ([CheckInID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1 for not checkin and 0 for checkin', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'ConsultantCheckInTxn', @level2type = N'COLUMN', @level2name = N'IsNotCheckIn';


GO

