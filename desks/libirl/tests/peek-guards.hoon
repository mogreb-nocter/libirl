/-  sur=libirl
/+  *test-agent
/+  *test
/=  agent  /app/libirl
|%
++  foreign-peek-refused
  |=  path=path
  ^-  tang
  =/  b=bowl  %*(. *bowl dap %libirl, our ~zod, src ~nec)
  =/  result=(each (unit (unit cage)) tang)
    (mule |.((~(on-peek agent b) path)))
  (expect !>(?=(%| -.result)))
++  test-foreign-shelves-peek-refused
  (foreign-peek-refused /x/shelves)
++  test-foreign-preview-peek-refused
  (foreign-peek-refused /x/shelf-preview)
++  test-foreign-commonplace-peek-refused
  (foreign-peek-refused /x/commonplace)
++  test-foreign-register-peek-refused
  (foreign-peek-refused /x/register)
--