CREATE TABLE [dbo].[MediaTypeMaster] (
    [MediaTypeMasterID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [MediaType]         VARCHAR (250)    NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [IsActive]          BIT              NULL,
    CONSTRAINT [PK_MediaTypeMaster] PRIMARY KEY CLUSTERED ([MediaTypeMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

