CREATE TABLE [dbo].[PortalApiCandidate] (
    [PortalApiID]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ResumeID]     VARCHAR (50)     NULL,
    [ResumeData]   VARCHAR (MAX)    NULL,
    [CreatedDate]  DATETIME         NULL,
    [PortalNameID] INT              NULL,
    [CompanyID]    TINYINT          CONSTRAINT [DF_PortalApiCandidate_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [IsCreated]    BIT              CONSTRAINT [DF_PortalApiCandidate_IsCreated] DEFAULT ((0)) NOT NULL,
    [LinkID]       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_PortalApiCandidate] PRIMARY KEY CLUSTERED ([PortalApiID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

