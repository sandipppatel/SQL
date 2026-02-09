

CREATE PROCEDURE [NotUsed_Beta_usp_Requirement_BillRate_PayRate_Cal] 
--=========================================
	--Author		: HARESH KYADA
	--Created date	: 11/10/2017
	--Description	: Calculation for Bill Rate and Pay Rate calculation
--===============================================
@JobTitleID INT=NULL
,@ClientID INT=NULL
,@CategoryID INT =NULL
,@BillRate DECIMAL(8,2)=NULL
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		
		DECLARE @DiscountPercentage DECIMAL(8,4)
		DECLARE @ActualBillRate DECIMAL(8,2)
		DECLARE @PayRate DECIMAL(8,2)
		
		IF @CompanyID IS NULL OR @CompanyID=0
			BEGIN
				SET @CompanyID=1
			END
		IF @CompanyID=1
			BEGIN
				IF (@ClientID = 39) -- 39 --'Johnson & Johnson'
					BEGIN
						IF(@CategoryID=1)--IT-JOBS
							BEGIN
								IF(@BillRate<=50)
									BEGIN
										SET @PayRate=@BillRate *0.63
									END
								ELSE IF(@BillRate>50 AND @BillRate <= 80)
									BEGIN
										SET @PayRate=@BillRate *0.59
									END
								ELSE IF(@BillRate>80 AND @BillRate <= 100)
									BEGIN
										SET @PayRate=@BillRate *0.56
									END
								ELSE IF(@BillRate>100)
									BEGIN
										SET @PayRate=@BillRate *0.53
									END
							END
						ELSE IF(@CategoryID=2 OR @CategoryID=8) -- 2 --NON-IT(finance/engr/real estate) --8 --Clinical/Scientific'
							BEGIN                    
								SET @PayRate=@BillRate * 0.65
							END
						ELSE -- FOR ALL OTHER CATEGORY FOR 'Johnson & Johnson'
							BEGIN
								SET @PayRate=@BillRate * 0.70
							END  
					END
				ELSE IF (@ClientID= 26)--First Energy
					BEGIN
						IF NOT EXISTS (SELECT JobtitleID 
										FROM JobTitleMaster 
										WHERE (JobTitleText like '%Meter Reader%' OR JobTitleText like '%Call Center%')
										AND JobTitleID =@JobTitleID)
							BEGIN
								IF(@BillRate<=25)
									BEGIN												  
										SET @PayRate=@BillRate /1.36
									END
								IF(@BillRate>25)
									BEGIN												  
										SET @PayRate=@BillRate /1.41
									END
							END
						ELSE -- IF NOT (Meter Reader and Call Center) THEN Do regular calculation 
							BEGIN 
								SET @PayRate=@BillRate * 0.70
							END
					END
				ELSE IF(@ClientID = 249) -- FaceBook
					BEGIN
						IF(@CategoryID = 1)--IT-JOBS
							BEGIN
								SET @PayRate=@BillRate * 0.62
							END
						ELSE IF(@CategoryID = 9)--Project/Program Management
							BEGIN
								SET @PayRate=@BillRate *0.63
							END
						ELSE IF (@CategoryID = 10)--Research
							BEGIN
								SET @PayRate=@BillRate *0.59
							END
						ELSE
							BEGIN
								SET @PayRate=@BillRate *0.70
							END
					END
				ELSE -- REST OF ALL CLIENT 
					BEGIN
						SET @PayRate=@BillRate * 0.70
					END
			END
		ELSE 
			BEGIN
				SET @PayRate=@BillRate * 0.50
			END

		SELECT @DiscountPercentage=SUM(DiscountPercentage)
			FROM ClientDiscount WITH (NOLOCK)
				WHERE ClientID = @ClientID

		IF(@DiscountPercentage IS NOT NULL)
			BEGIN
				IF @DiscountPercentage>1 
					BEGIN
						SET @DiscountPercentage=convert(DECIMAL(4,4),(@DiscountPercentage/100))
					END
			END 
		SET @ActualBillRate=@BillRate * (1 - ISNULL(@DiscountPercentage,0))
		
		SELECT @PayRate AS PayRate, @ActualBillRate AS ActualBillRate

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

