
CREATE PROCEDURE [Usp_SC_Get_JobRequirementsforVideoFiles]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	4 April 2022
-- Description:	Get Job Requirements
-- EXEC Usp_SC_Get_JobRequirementsforVideoFiles 3753

-- Revised History:
--  Name : Vishakha thorave
--	Date : 05/02/2022
--	DESC :To find and update SourceAbled logged in clientid into sourcepros
-- =============================================
-- Add the parameters for the stored procedure here
@RequirementID INT = 0,
@ClientID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
            BEGIN TRY
			 SELECT @ClientID = ClientID FROM ClientAtsTxn WITH(NOLOCK) WHERE MappingClientID = @ClientID
	                 SELECT
						  rm.RequirementID								
						 ,RD.FileName 
						 ,RD.FileType 
						 ,RD.FileExtension 
					 from 
					      RequirementMaster rm WITH (NOLOCK)
					      inner join RequirementDocument RD WITH (NOLOCK)
					       on RD.RequirementID = rm.RequirementID
					 where 
					      rm.RequirementID = @RequirementID    
					      And rm.ClientID =@ClientID 
             END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

