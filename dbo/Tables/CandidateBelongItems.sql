CREATE TABLE [dbo].[CandidateBelongItems] (
    [ItemsID]         INT              IDENTITY (1, 1) NOT NULL,
    [Items]           VARCHAR (250)    NOT NULL,
    [OfferAcceptedID] INT              NOT NULL,
    [CandidateID]     INT              NOT NULL,
    [CompanyID]       INT              NOT NULL,
    [IsLaptop]        BIT              NOT NULL,
    [IsLaptopCharger] BIT              NOT NULL,
    [IsCellPhone]     BIT              NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateBelongItems] PRIMARY KEY CLUSTERED ([ItemsID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateBelongItems_OfferAcceptedMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

