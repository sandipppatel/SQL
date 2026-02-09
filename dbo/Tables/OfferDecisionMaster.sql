CREATE TABLE [dbo].[OfferDecisionMaster] (
    [OfferDecisionID]   INT              IDENTITY (1, 1) NOT NULL,
    [OfferDecisionText] VARCHAR (50)     NOT NULL,
    [CompanyID]         INT              NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferDecisionMaster] PRIMARY KEY CLUSTERED ([OfferDecisionID] ASC) WITH (FILLFACTOR = 90)
);


GO

