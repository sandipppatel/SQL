CREATE TABLE [dbo].[FieldGlassMaster] (
    [FieldglassID]          INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FieldglassData]        VARCHAR (MAX)    NULL,
    [CreatedDate]           DATETIME         NULL,
    [IsImport]              BIT              CONSTRAINT [DF_FieldGlassMaster_IsImport] DEFAULT ((0)) NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_FieldGlassMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [RequirementCode]       VARCHAR (150)    NULL,
    [RequirementID]         INT              NULL,
    [ClientID]              INT              NULL,
    [RequirementClientCode] VARCHAR (100)    NULL,
    [FGStatus]              VARCHAR (50)     NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [JAI]                   DECIMAL (18)     NULL,
    [LAI]                   DECIMAL (18)     NULL,
    [ScoreUrl]              VARCHAR (255)    NULL,
    [CityName]              VARCHAR (50)     NULL,
    [Zipcode]               VARCHAR (20)     NULL,
    [JobDescription]        VARCHAR (MAX)    NULL,
    [JobTitle]              VARCHAR (100)    NULL,
    [ETag]                  VARCHAR (50)     NULL,
    CONSTRAINT [PK_FieldGlassMaster] PRIMARY KEY CLUSTERED ([FieldglassID] ASC) WITH (FILLFACTOR = 90)
);


GO

