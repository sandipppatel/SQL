CREATE TABLE [dbo].[NewTextUsers] (
    [ID]              INT           IDENTITY (1, 1) NOT NULL,
    [DisplayUserName] VARCHAR (100) NULL,
    [RoleName]        VARCHAR (100) NULL,
    [UserEmail]       VARCHAR (255) NULL,
    [RoleID]          INT           NULL,
    CONSTRAINT [PK__NewTextU__3214EC27EF6A8421] PRIMARY KEY CLUSTERED ([ID] ASC)
);


GO

