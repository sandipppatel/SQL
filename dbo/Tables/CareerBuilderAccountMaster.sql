CREATE TABLE [dbo].[CareerBuilderAccountMaster] (
    [CareerBuilderAccountID] INT              IDENTITY (1, 1) NOT NULL,
    [UserEmail]              VARCHAR (250)    NULL,
    [Password]               NVARCHAR (250)   NULL,
    [IsActive]               BIT              NULL,
    [CreatedBy]              INT              NULL,
    [CreatedDate]            DATETIME         NULL,
    [ModifiedBy]             INT              NULL,
    [ModifiedDate]           DATETIME         NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CareerBuilderAccountMaster] PRIMARY KEY CLUSTERED ([CareerBuilderAccountID] ASC) WITH (FILLFACTOR = 90)
);


GO

