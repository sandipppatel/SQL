CREATE TYPE [dbo].[Beta_ClientCheckOnOfferAcceptedType] AS TABLE (
    [UserClientCheckID] INT           NULL,
    [ClientCheckID]     INT           NULL,
    [IsChecked]         BIT           NULL,
    [UserComment]       VARCHAR (MAX) NULL);


GO

