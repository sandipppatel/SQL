CREATE TABLE [dbo].[UkUniversities] (
    [index]            BIGINT           NULL,
    [ID]               BIGINT           NULL,
    [University]       VARCHAR (MAX)    NULL,
    [PostCode]         VARCHAR (MAX)    NULL,
    [Reigon]           VARCHAR (MAX)    NULL,
    [TownCity]         VARCHAR (MAX)    NULL,
    [ContactEmail]     VARCHAR (MAX)    NULL,
    [ContactNumber]    VARCHAR (MAX)    NULL,
    [NumberOfStudents] FLOAT (53)       NULL,
    [URLLink]          VARCHAR (MAX)    NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL
);


GO

