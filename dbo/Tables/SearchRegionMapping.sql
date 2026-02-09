CREATE TABLE [dbo].[SearchRegionMapping] (
    [SearchRegionMappingID] INT            IDENTITY (1, 1) NOT NULL,
    [RegionName]            NVARCHAR (100) NOT NULL,
    [CountryID]             INT            NULL,
    [TalentChannelID]       INT            NULL,
    [IsActive]              BIT            CONSTRAINT [DF__SearchReg__IsAct__002CFDCC] DEFAULT ((1)) NOT NULL,
    [CreatedDate]           DATETIME       CONSTRAINT [DF__SearchReg__Creat__01212205] DEFAULT (getdate()) NOT NULL,
    [CompanyID]             INT            NULL,
    [ClientID]              INT            NULL,
    CONSTRAINT [PK__SearchRe__BBC950B1AACBAD5E] PRIMARY KEY CLUSTERED ([SearchRegionMappingID] ASC),
    CONSTRAINT [UQ__SearchRe__A6A5AD7AD14B20E9] UNIQUE NONCLUSTERED ([RegionName] ASC)
);


GO

