CREATE TABLE [dbo].[RegistrationSourceMaster] (
    [RegistrationSourceMasterID] INT           IDENTITY (1, 1) NOT NULL,
    [Source]                     VARCHAR (500) NOT NULL,
    [SourceDomain]               VARCHAR (500) NOT NULL,
    [IsActive]                   BIT           CONSTRAINT [DF__Registrat__IsAct__049FA8C0] DEFAULT ((1)) NOT NULL,
    [CreatedBy]                  INT           NOT NULL,
    [CreatedDate]                DATETIME      CONSTRAINT [DF__Registrat__Creat__0593CCF9] DEFAULT (getdate()) NOT NULL,
    [UpdatedBy]                  INT           NULL,
    [UpdatedDate]                DATETIME      NULL,
    CONSTRAINT [PK__Registra__BC9D708F90B96127] PRIMARY KEY CLUSTERED ([RegistrationSourceMasterID] ASC)
);


GO

