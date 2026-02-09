CREATE TABLE [dbo].[LoginTypeMaster] (
    [LoginTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [LoginTypeText] VARCHAR (100)    NOT NULL,
    [IsActive]      BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]   DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]     INT              NOT NULL,
    [ModifiedDate]  DATETIME         NULL,
    [ModifiedBy]    INT              NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([LoginTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

