CREATE TABLE [dbo].[SendCodeExpiry] (
    [SendCodeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]  INT              NOT NULL,
    [SentDateTime] DATETIME         NOT NULL,
    [IsSent]       BIT              CONSTRAINT [DF_SendCodeExpiry_IsSent] DEFAULT ((0)) NOT NULL,
    [Code]         VARCHAR (10)     NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SendCodeExpiry] PRIMARY KEY CLUSTERED ([SendCodeID] ASC) WITH (FILLFACTOR = 90)
);


GO

