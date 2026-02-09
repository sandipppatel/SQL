CREATE TABLE [dbo].[RegisterCode] (
    [RegisterCodeId] INT              IDENTITY (1, 1) NOT NULL,
    [RegisterCode]   VARCHAR (15)     NOT NULL,
    [ExpiryDate]     DATETIME         NOT NULL,
    [IsActive]       BIT              CONSTRAINT [DF_RegisterCode_IsActive] DEFAULT ((0)) NOT NULL,
    [DiscountValue]  DECIMAL (18)     NULL,
    [Message]        VARCHAR (500)    NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RegisterCode] PRIMARY KEY CLUSTERED ([RegisterCodeId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

