CREATE TABLE [dbo].[MemberTypeMaster] (
    [MemberTypeID] INT          IDENTITY (1, 1) NOT NULL,
    [MemberType]   VARCHAR (20) NOT NULL,
    PRIMARY KEY CLUSTERED ([MemberTypeID] ASC) WITH (FILLFACTOR = 85)
);


GO

