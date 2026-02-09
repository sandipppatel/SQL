CREATE PROCEDURE [Beta_usp_IsExist_RchilliDetailsMaster_ByCandidate] 
/*
Author		:	Sweta Rana
Created ON.	:	1-12-2020
Description :	check whether candidate existin RchilliDetailsMaster
Parameter	:	
*/
 @CandidateID int=0,
 @CompanyID TINYINT=0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		--Declare @ID int=0
	
		SELECT TOP 1 RchilliDetailsMasterID FROM RchilliDetailsMaster RD WITH(NOLOCK)
		WHERE RD.CandidateID=@CandidateID
		AND RD.CompanyID=@CompanyID

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

