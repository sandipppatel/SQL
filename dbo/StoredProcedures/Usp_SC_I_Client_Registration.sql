
CREATE PROCEDURE[Usp_SC_I_Client_Registration]
-- =============================================
-- Author		: Haresh Kyada		
-- Create date	: 10 NOV 2022
-- Description	: Create New client Frm Rangam admin client management
-- =============================================
@EmailDomain VARCHAR(100) = NULL
,@OrganizationName VARCHAR(100) = NULL
,@FirstName VARCHAR(50) = NULL
,@LastName VARCHAR(50) = NULL
,@HiringManagerEmail VARCHAR(255) = NULL
,@Phone VARCHAR(100) = NULL
,@CityName VARCHAR(50)=NULL
,@StateName VARCHAR(50)=NULL
,@ZIPCode VARCHAR(20)=NULL
,@ZIPCodeID INT=0
,@CompanyID INT = 1


AS
    BEGIN         
		BEGIN TRY
	    SET NOCOUNT ON;
        
		DECLARE @ID INT=0
		DECLARE @ClientID INT=0
		DECLARE @PWD VARCHAR(100)=NULL
		DECLARE @LocationID INT=1

		EXEC usp_sc_I_Employer_Registration 
			@Pwd 
			,@EmailDomain
			,@OrganizationName
			,@FirstName
			,@LastName
			,@HiringManagerEmail
			,@Phone
			,@CompanyID
			,@ClientID
			,@LocationID


		
		SELECT @ClientID=ClientID FROM ClientMaster WITH(NOLOCK) WHERE ClientName=@OrganizationName
		
		IF(@ClientID>0)
			BEGIN
				IF NOT EXISTS( SELECT 1 FROM ClientAddressTxn WITH(NOLOCK) WHERE ClientID=@ClientID)
					BEGIN
						EXEC dbo.Usp_SC_IU_AddressMaster 
								 NULL
								,NULL
								,@ZIPCodeID
								,0
								,@CompanyID
								,@ID OUTPUT
						--add [CandidateContactTxn] for new address
						IF(@ID>0 AND @ClientID>0)
							BEGIN
								INSERT INTO [dbo].[ClientAddressTxn]
									([AddressID]
									,[ClientID]
								)  
								VALUES (@ID
									,@ClientID
									) 
							END
					END
			END
		
		SELECT @ClientID
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling
	END CATCH
END;


select * from ClientTrainingRequiredTxn

GO

