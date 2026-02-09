CREATE TABLE [dbo].[NewsMediaTypeMaster] (
    [MediaTypeMasterID] TINYINT          IDENTITY (1, 1) NOT NULL,
    [MediaType]         VARCHAR (250)    NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_MediaTypeMaster1] PRIMARY KEY CLUSTERED ([MediaTypeMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

