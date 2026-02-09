CREATE TABLE [dbo].[UserTypeMaster] (
    [UserTypeID]   TINYINT          IDENTITY (1, 1) NOT NULL,
    [UserTypeText] VARCHAR (25)     NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__UserType__UserTypeID] PRIMARY KEY CLUSTERED ([UserTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

