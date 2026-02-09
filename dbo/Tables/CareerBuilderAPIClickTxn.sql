CREATE TABLE [dbo].[CareerBuilderAPIClickTxn] (
    [CareerBuilderAPIClickID] INT           IDENTITY (1, 1) NOT NULL,
    [CareerBuilderAccountID]  INT           NOT NULL,
    [RequestDate]             DATETIME      NOT NULL,
    [UserID]                  INT           NOT NULL,
    [IsClickUsed]             BIT           NOT NULL,
    [IsLimitOver]             BIT           NULL,
    [ResumeID]                VARCHAR (500) NOT NULL,
    [IsDuplicateClick]        BIT           NOT NULL,
    CONSTRAINT [PK_CareerBuilderAPIClickTxn] PRIMARY KEY CLUSTERED ([CareerBuilderAPIClickID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CareerBuilderAPIClickTxn_CareerBuilderAccountMaster] FOREIGN KEY ([CareerBuilderAccountID]) REFERENCES [dbo].[CareerBuilderAccountMaster] ([CareerBuilderAccountID])
);


GO

