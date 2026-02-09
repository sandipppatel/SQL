
CREATE PROCEDURE[Usp_SC_GetAll_TalentChannel]
-- =============================================
-- Author:		Aravindhan
-- Create date: 02-21-2022
-- Description: Get all Talent Channel list
-- EXEC Usp_SC_GetAll_TalentChannel
-- =============================================
--Update History
-------------------------------------------------------------------------------
--Sr.No      Updated date			 Updated By			Description 
-- 1.        08 Aug 2023			 Toseef				Add @NotUsedParam param
-- 2.        20 Oct 2023			 Toseef				removed @NotUsedParam param

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 SELECT 
		    [TalentChannelID]
		   ,[DatabaseName]
           ,[DatabaseDisplayName]
           ,[IsPrimary]
           ,[IsActive]      
  FROM [SourceAbled].[dbo].[TalentChannel] WITH(NOLOCK)
	END TRY
	BEGIN CATCH	    
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

