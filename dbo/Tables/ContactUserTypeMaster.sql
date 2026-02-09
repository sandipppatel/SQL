CREATE TABLE [dbo].[ContactUserTypeMaster] (
    [ContactUserTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [ContactUserTypeText] VARCHAR (100)    NOT NULL,
    [IsActive]            BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]           INT              NOT NULL,
    [CreatedDate]         DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([ContactUserTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

