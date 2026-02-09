CREATE TABLE [dbo].[AuditModuleMaster] (
    [AuditModuleMasterID] INT           IDENTITY (1, 1) NOT NULL,
    [ModuleName]          VARCHAR (500) NOT NULL,
    [IsActive]            BIT           CONSTRAINT [DF__AuditModu__IsAct__7FDAF3A3] DEFAULT ((1)) NOT NULL,
    [CreatedBy]           INT           NOT NULL,
    [CreatedDate]         DATETIME      CONSTRAINT [DF__AuditModu__Creat__00CF17DC] DEFAULT (getdate()) NOT NULL,
    [UpdatedBy]           INT           NULL,
    [UpdatedDate]         DATETIME      NULL,
    CONSTRAINT [PK__AuditMod__62B549BCE58849B9] PRIMARY KEY CLUSTERED ([AuditModuleMasterID] ASC)
);


GO

