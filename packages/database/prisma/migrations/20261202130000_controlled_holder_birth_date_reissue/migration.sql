-- Keep dependent cards immutable and permit a holder reissue only alongside
-- a real birth-date correction and a new non-null card number.
CREATE OR REPLACE FUNCTION quali_prevent_holder_card_number_change()
RETURNS trigger AS $$
BEGIN
  IF OLD."cardNumber" IS NOT NULL
     AND NEW."cardNumber" IS DISTINCT FROM OLD."cardNumber" THEN
    IF NEW."cardNumber" IS NOT NULL
       AND NEW."birthDate" IS NOT NULL
       AND NEW."birthDate" IS DISTINCT FROM OLD."birthDate" THEN
      RETURN NEW;
    END IF;
    RAISE EXCEPTION 'O número do cartão emitido é permanente e não pode ser alterado.'
      USING ERRCODE = '23514';
  END IF;
  IF OLD."cardNumber" IS NOT NULL
     AND NEW."birthDate" IS DISTINCT FROM OLD."birthDate" THEN
    RAISE EXCEPTION 'A correção de nascimento exige reemissão do cartão.'
      USING ERRCODE = '23514';
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER finance_customer_card_number_immutable ON "FinanceCustomer";
CREATE TRIGGER finance_customer_card_number_immutable
BEFORE UPDATE OF "cardNumber", "birthDate" ON "FinanceCustomer"
FOR EACH ROW EXECUTE FUNCTION quali_prevent_holder_card_number_change();
