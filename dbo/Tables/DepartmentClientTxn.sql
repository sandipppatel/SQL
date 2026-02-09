CREATE TABLE [dbo].[DepartmentClientTxn] (
    [DepartmentClientTxnId] INT              IDENTITY (1, 1) NOT NULL,
    [DepartmentID]          INT              NOT NULL,
    [ClientID]              INT              NOT NULL,
    [CreatedDate]           DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]             INT              NOT NULL,
    [ModifiedBy]            INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [DepartmentDescription] VARCHAR (450)    NULL,
    [IsActive]              BIT              NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([DepartmentClientTxnId] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    FOREIGN KEY ([DepartmentID]) REFERENCES [dbo].[DepartmentMaster] ([DepartmentID])
);


GO

