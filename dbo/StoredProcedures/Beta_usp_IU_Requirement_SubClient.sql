

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_IU_Requirement_SubClient] 
/*
	Author		:	Haresh 
	Created date:	11/10/2017
	Description	:	Requirement Sub Client...
 	Parameters	:	EXEC	 [dbo].[[usp_IU_Requirement_SubClient]] 
							@RequirementID  = 115225 ,
							@SubClientIDs =  NULL 
*/
(
@RequirementID INT = 0
,@SubClientID INT=0
,@CompanyID TINYINT=0
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
		
		IF (@SubClientID<>0 )
			BEGIN
				IF NOT EXISTS(SELECT * FROM RequirementSubClientTxn WHERE SubClientID=@SubClientID
					AND RequirementID=@RequirementID)
					BEGIN
						INSERT INTO RequirementSubClientTxn(SubClientID,RequirementID,CompanyID)
							VALUES(@SubClientID,@RequirementID,@CompanyID)
				
					END
				ELSE
					UPDATE RequirementSubClientTxn SET SubClientID=@SubClientID
						,CompanyID=@CompanyID WHERE RequirementID=@RequirementID
			END
		ELSE
			BEGIN
				DELETE FROM RequirementSubClientTxn WHERE RequirementID = @RequirementID			    		
			END    
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

