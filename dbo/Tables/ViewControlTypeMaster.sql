CREATE TABLE [dbo].[ViewControlTypeMaster] (
    [ViewControlTypeID] INT              IDENTITY (1, 1) NOT NULL,
    [ControlTypeName]   VARCHAR (50)     NULL,
    [Autocomplete]      BIT              DEFAULT ((0)) NOT NULL,
    [Multiselect]       BIT              DEFAULT ((0)) NOT NULL,
    [IsActive]          BIT              DEFAULT ((1)) NOT NULL,
    [CreatedBy]         INT              NOT NULL,
    [CreatedDate]       DATETIME         NOT NULL,
    [ModifiedBy]        INT              NULL,
    [ModifiedDate]      DATETIME         NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ViewControlTypeMaster] PRIMARY KEY CLUSTERED ([ViewControlTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

