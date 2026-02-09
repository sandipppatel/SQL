
CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_AddressMaster] 
-- =============================================  
-- Author:  Haresh Kyada  
-- Create date: -02 JAN 2025  
-- Description: clone the candidate data  
-- =============================================  
@LinkID AS UNIQUEIDENTIFIER = NULL,  
@AM_LinkID UNIQUEIDENTIFIER = NULL,
@AM_ZIPCode NVARCHAR(30)=NULL,
@AM_ZIPCodeCityName VARCHAR(100)=NULL,
@AM_ZIPCodeStateName VARCHAR(100)=NULL,
@AM_CountryName VARCHAR(100)=NULL,
@AM_Address1 VARCHAR(200)=NULL,
@AM_Address2 VARCHAR(200)=NULL,
@CompanyID INT =1
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  DECLARE @CandidateID AS INT;  
  DECLARE   
	@AddressID INT=0  
  SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID  AND CompanyID=@CompanyID
  SELECT @AddressID=AddressID FROM CandidateContactTxn CM WITH(NOLOCK) WHERE CandidateID=@CandidateID  AND CompanyID=@CompanyID
  IF(@AddressID=0)  
   BEGIN  
    SET @AddressID=NULL  
   END  
  
IF(@CandidateID>0)    
   BEGIN    
    IF (@AM_LinkID IS NOT NULL)    
     BEGIN    
	
	 DECLARE @ZipcodeID INT=0
	SELECT @ZipcodeID=ZM.ZIPCodeID
		FROM ZipcodeMAster ZM WITH(NOLOCK)						
					INNER JOIN CityMaster city 
						ON city.CityID=ZM.CityID
					INNER JOIN StateMaster SM WITH(NOLOCK)
						ON SM.StateID=city.StateID
					INNER JOIN CountryMaster CN WITH(NOLOCK)
						ON CN.CountryID=SM.CountryID
				WHERE ZM.Zipcode = @AM_ZIPCode AND city.CityName=@AM_ZIPCodeCityName AND SM.StateName=@AM_ZIPCodeStateName; 
	 IF(@ZipcodeID>0)
		BEGIN
			IF (@AddressID IS NULL)    
				BEGIN    		
					INSERT INTO AddressMAster (Address1,Address2,ZIPCodeID,CompanyID,LinkID)    
							VALUES (@AM_Address1,@AM_Address2,@ZipcodeID,@CompanyID,  @AM_LinkID)
					SET @AddressID=IDENT_CURRENT('AddressMaster');

					insert into CandidateContactTxn(AddressID,CandidateID,CompanyID)
					Values(@AddressID,@CandidateID,@CompanyID)
			   END;    
			ELSE         
				BEGIN    
					UPDATE AddressMAster    
					   SET Address1=@AM_Address1,  
					   Address2=@AM_Address2,  
					   ZIPCodeID=@ZipcodeID
					WHERE LinkID = @AM_LinkID   AND AddressID=@AddressID  
				END;    
		END;   
	END; 
   END      
   
 END TRY  
 BEGIN CATCH    
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO

