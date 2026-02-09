





CREATE PROCEDURE [Beta_usp_Candidate_AlreadyExists] 
/*
Author		:	Nehal T.
Created ON.	:	10/10/2016
Description :	check whether candidate exist for same First Name, Last Name, Zip code and City
Parameter	:	Will provide you soon
*/
 @FirstName VARCHAR(50)=NULL,
 @LastName VARCHAR(50)=NULL,
 @ZipCode NVARCHAR(6)=NULL,
 @CityName VARCHAR(100)=NULL
 ,@CompanyID TINYINT=NULL
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		IF ((@FirstName <> '' AND @FirstName IS NOT NULL) AND
			(@LastName <> '' AND @LastName IS NOT NULL) AND
			(@ZipCode <> '' AND @ZipCode IS NOT NULL) AND
			(@CityName <> '' AND @CityName IS NOT NULL))

		BEGIN
			SELECT CM.CandidateID 
			FROM CandidateMaster CM WITH (NOLOCK) 
				INNER JOIN CandidateContactTxn CCT WITH (NOLOCK) ON CM.CandidateID = CCT.CandidateID
				LEFT JOIN AddressMaster AM WITH (NOLOCK) ON AM.AddressID = CCT.AddressID
				LEFT JOIN ZIPCodeMaster ZM WITH (NOLOCK) ON ZM.ZIPCodeID = AM.ZIPCodeID
				LEFT JOIN CityMaster CIM WITH (NOLOCK) ON CIM.CityID = ZM.CityID
			WHERE CM.CompanyID=@CompanyID AND(FirstName = @FirstName
				AND	LastName = @LastName
				AND ZM.ZIPCode = @ZipCode
				AND CIM.CityName = @CityName) --AND CM.CandidateID <> @CandidateID
		END

  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

