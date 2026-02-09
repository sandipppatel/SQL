CREATE TYPE [dbo].[TT_SC_JobUploadInsertType] AS TABLE (
    [JobTitle]       VARCHAR (250) NULL,
    [Location]       VARCHAR (200) NULL,
    [ZipCode]        VARCHAR (200) NULL,
    [JobDescription] VARCHAR (MAX) NULL,
    [IsActive]       BIT           NOT NULL,
    [CreatedDate]    DATETIME      NULL,
    [ID]             INT           NULL,
    [Qualification]  VARCHAR (100) NULL,
    [Experience]     VARCHAR (20)  NULL,
    [JobType]        VARCHAR (100) NULL,
    [Client]         VARCHAR (100) NULL,
    [Source]         VARCHAR (100) NULL);


GO

