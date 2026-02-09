CREATE TABLE [dbo].[WithdrawMasterLog] (
    [WithdrawMasterLogID] INT              IDENTITY (1, 1) NOT NULL,
    [WithdrawID]          INT              NOT NULL,
    [WithdrawComment]     VARCHAR (MAX)    NULL,
    [MultipleSelectionID] INT              NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [SourceComment]       VARCHAR (100)    NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([WithdrawMasterLogID] ASC) WITH (FILLFACTOR = 90)
);


GO

